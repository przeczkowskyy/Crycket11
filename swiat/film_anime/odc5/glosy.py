# -*- coding: utf-8 -*-
"""Głosy odcinka 5 (japońskie, 54 kwestie). Te same narzędzia, wzory głosów i charakteryzacja co w ../odc3/glosy.py i ../odc4/glosy.py (wczytane, nie skopiowane); tu są kwestie, czterej nowi aktorzy (smok, leniwiec, tygrys, ufoludek), megafon smoka i chór drużyny.
Smok ma JEDNEGO aktora: „smok_wielki” to dokładnie ten sam mały głos, tylko zwolniony, obniżony i puszczony przez megafon. Dlatego melodia i sposób mówienia zdradzają go dopiero po zwrocie akcji.
PYTHONUTF8=1 python -B swiat/film_anime/odc5/glosy.py dlugosci             → słownik NAGRANE do scenariusza: ile klatek trwa każda kwestia
PYTHONUTF8=1 python -B swiat/film_anime/odc5/glosy.py                      → robocze/film_anime5/dzwiek/glosy_surowe.npy (czyta je dzwiek.py), w miejscach z aktualnego scenariusza
PYTHONUTF8=1 python -B swiat/film_anime/odc5/glosy.py czasy                → to samo i nowy glosy.json (kto, od, do, głośność klatka po klatce); uwaga: według niego ruszają się usta
PYTHONUTF8=1 python -B swiat/film_anime/odc5/glosy.py generuj [ile] [folder …] → brakujące podejścia do robocze/film_anime5/glosy_podejscia/
PYTHONUTF8=1 python -B swiat/film_anime/odc5/glosy.py posluchaj            → robocze/film_anime5/dzwiek/glosy_po_kolei.mp3, _opis.txt (sceny z czasami) i .mp4 (to samo z napisami): rozmowy po kolei, do odsłuchu"""
import functools, importlib.util, math, os, shutil, subprocess, sys
os.environ.update(ODC="5", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: narzędzia z odcinka 3 biorą potem te same)
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("glosy_odc3", os.path.join(OD.WSP, "odc3", "glosy.py")); G = importlib.util.module_from_spec(_p); _p.loader.exec_module(G); os.environ["ODC"] = "5"
import numpy as np  # noqa: E402
from scipy.io import wavfile  # noqa: E402
from scipy.ndimage import maximum_filter1d, uniform_filter1d  # noqa: E402
from scipy.signal import butter, resample_poly, sosfilt, sosfiltfilt  # noqa: E402
W, K, R, KL = G.W, G.K, G.R, G.KL
assert G.S is S and "film_anime5" in G.POD
if not os.path.isdir(os.path.join(G.POD, "wzory")):  # głosy znanych postaci: wzory z odcinka 4 i mama z odcinka 3
    shutil.copytree(os.path.join(OD.DOM + "/../film_anime4/glosy_podejscia/wzory"), os.path.join(G.POD, "wzory"))
    for _e in (".npy", ".wav"): shutil.copyfile(OD.DOM + "/../film_anime3/glosy_podejscia/g20b/001" + _e, os.path.join(G.POD, "wzory", "mama" + _e))
if not os.path.exists(os.path.join(G.POD, "wzory", "un_ni.wav")): shutil.copyfile(OD.DOM + "/../film_anime3/glosy_podejscia/g02b/007.wav", os.path.join(G.POD, "wzory", "un_ni.wav"))  # „Un! Ni da yo!” z pierwszej sekundy odcinka 3: g47 to dokładnie to samo nagranie

# ------------------------------------------------------------------ obsada: znani aktorzy z tych samych wzorów co wcześniej, czterej nowi z przesłuchań: smok m4/002 (255 Hz, najkrótsze gardło), leniwiec l1/003 (125 Hz), tygrysica t1/003 (162 Hz), ufoludek x1/001 (521 Hz)
G.OPIS.update(m1="A small boy's voice, high register, soft, slightly husky and breathy, timid and gentle.", m2="A shy little boy's voice, light and thin, medium-high register, warm, soft-spoken, slightly trembling.",
              m3="A young child's voice, thin and airy, high register, gentle, careful, a little hoarse.", m4="A quiet nine-year-old boy's voice, clear and soft, medium-high register, slightly nasal, modest.",
              l1="A mellow, friendly man's voice, low register, round and soft, extremely slow and relaxed, smiling.", l2="A warm, good-natured young man's voice, mid-low register, drawling every vowel, wide awake and cheerful but incredibly slow.", l3="A gentle baritone voice, soft and woolly, very slow, every syllable stretched, curious.",
              t1="A low, warm adult woman's alto voice, calm, rich and velvety, motherly strength.", t2="A deep, smoky contralto woman's voice, calm, tender and dignified.", t3="A low, soft, mature woman's voice, steady, warm and quiet, with deep chest resonance.",
              x1="A tiny, bubbly cartoon creature's voice, very high-pitched, round, soft and squeaky, extremely polite.", x2="A very small, cute alien voice, high-pitched, nasal, gentle, with a wet, bubbly quality.", x3="A tiny fairy-like voice, high and airy, sweet, careful, perfectly polite.")
_U, _D, _P, _K, _G, _L, _B, _N, _Q, _MM, _M, _SL, _T, _X = ("wzory/" + k for k in ("urzednik", "dziewiatka", "pingwin", "kotek", "goryl", "dama", "golab", "narrator", "komentator", "mama", "smok", "leniwiec", "tygrys", "ufoludek"))
_MT, _MG = "……ぼくが、見えるの？　だれにも、言わないで。……ぼく、ほんとは、ちっちゃいんだ。", "A shy, gentle little boy has been hiding for a very long time. Soft, careful, thin and warm, close to the microphone."
_LT, _LG = "<slow>やあーー……。ゆっくり……いこうよーー……。ちゃんと……まにあうからーー……。</slow>", "A friendly sloth, wide awake and cheerful, speaks in extreme slow motion. Every vowel is stretched, long pauses between the words, a smile in the voice."
_TT, _TG = "キャプテン。……ずっと、そばにいます。……なにも、変わりません。", "A huge, calm tigress kneels in front of her tiny captain and promises to stay. Low, warm, quiet, deep loyalty and tenderness."
_XT, _XG = "けっこうです。……ごちそうさまでした。……おさきに、しつれいします。", "A tiny alien with perfect manners politely declines, swallowing nervously. Small, careful, courteous."
_WIELKI = "A child pretends to be a gigantic, ancient monster. Very slow, heavy, menacing, as low as possible, every word stretched"
G.ROLE.clear(); G.ROLE.update({  # folder: (kwestia z uwagami dla aktora, opis gry, głos: nazwa z OPIS albo wzór „folder/numer”, najwyżej tyle odcinków po 40 ms)
    **{k: (_MT, _MG, k, 190) for k in ("m1", "m2", "m3", "m4")}, **{k: (_LT, _LG, k, 240) for k in ("l1", "l2", "l3")}, **{k: (_TT, _TG, k, 170) for k in ("t1", "t2", "t3")}, **{k: (_XT, _XG, k, 170) for k in ("x1", "x2", "x3")},
    # smok przez megafon: gra „wielkiego”, głos ten sam
    "g01a": ("[slow, bored, menacing]<slow>誰だ。……見えないな。</slow>", _WIELKI + ", bored, because nobody is worth noticing.", _M, 66), "g01b": ("[deep, slow, ominous]だれだ。……みえないなぁ。", _WIELKI + ", bored, because nobody is worth noticing.", _M, 66),
    "g03a": ("[slow, flat, indifferent]<slow>……誰も、いない。</slow>", _WIELKI + ", flat, as if stating the weather.", _M, 54), "g03b": ("[deep, slow, disappointed]……だれも……いない。", _WIELKI + ", flat, as if stating the weather, falling at the end.", _M, 54),
    "g12a": ("[slow, commanding]月よ。……<emphasis>落ちろ。</emphasis>", _WIELKI + ", giving an order to the moon itself, certain, not shouting.", _M, 58), "g12b": ("[deep, commanding, theatrical]つきよ。……<forceful>おちろ。</forceful>", _WIELKI + ", giving an order to the moon itself.", _M, 58),
    "g18a": ("[quiet, slow, ominous]……消灯だ。", _WIELKI + ", quiet and frightening, switching off all the lights in the world.", _M, 44), "g18b": ("[quiet, slow, ominous]<slow>しょうとうだ。</slow>", _WIELKI + ", quiet and frightening, switching off all the lights in the world.", _M, 44),
    # jedno nagranie na g27 i g28: udawany grzmot, potem opuszczony megafon i westchnienie
    "g27a": ("[roaring like a giant monster, loud]<forceful>見えん！　誰も、見えんぞ！</forceful>　[tiny, exhausted sigh of relief]……<soft>ふう。</soft>", "A shy little child pretends to be a gigantic monster, loud and threatening, then drops the act and lets out one tiny, tired sigh.", _M, 110),
    "g27b": ("[loud, theatrical, monstrous]見えん！　だれも、見えんぞー！[pause]……[relieved little sigh]ふうー……。", "A shy little child pretends to be a gigantic monster, loud and threatening, then drops the act and lets out one tiny, tired sigh.", _M, 110),
    "g28a": ("[tired, relieved, tiny]<soft>……ふう。</soft>", "A shy little child is exhausted from pretending to be a giant and lets out one small sigh with a bit of voice.", _M, 28), "g28b": ("[relieved sigh]ふうー……。", "A shy little child puts down something heavy and sighs with relief. Small, tired, cute, voiced.", _M, 28),
    # smok bez megafonu
    "g29a": ("[frightened, hopeful, hushed]……ぼくが、見えるの？", "A shy little child has been discovered. Frightened and at the same time secretly hopeful. Small, hushed, trembling, rising at the end.", _M, 46), "g29b": ("[startled, tiny]<soft>……ぼくが……見えるの？</soft>", "A shy little child has been discovered. Frightened and at the same time secretly hopeful. Small, breathless, rising at the end.", _M, 50),
    "g31a": ("[hurried, pleading]<fast>言わないで。</fast>……<soft>みんな、いなくなる。</soft>", "A shy little child begs someone to keep his secret. The first words are quick, the rest barely audible, afraid of being left alone.", _M, 70), "g31b": ("[pleading, afraid]いわないで。……[very quiet, sad]みんな……いなくなる。", "A shy little child begs someone to keep his secret, afraid of being left alone. Quick at first, then very quiet and slow.", _M, 72),
    "g33a": ("[small, ashamed, sad]影がないと……ただの、一だよ。", "A shy little child admits the thing that hurts the most. Small, slow, honest, voice almost breaking, but not crying.", _M, 68), "g33b": ("[quiet, trembling]<soft>かげがないと……</soft>ただの、いちだよ。", "A shy little child admits the thing that hurts the most. Small, slow, honest, on the edge of tears.", _M, 72),
    "g33c": ("[small, resigned, honest]影がないと……ぼく、ただの、一だよ。", "A shy little child admits the thing that hurts the most. Small, slow, honest, a sad little smile.", _M, 74),
    "g39a": ("[wiping tears, then bright and brave]……じゃあ、<forceful>勝負だ！</forceful>", "A shy little child wipes his tears and for the first time calls out in his own voice, with a full chest, brave and happy.", _M, 46), "g39b": ("[sniffling, smiling]……じゃあ……[loud, brave, joyful]勝負だ！", "A shy little child wipes his tears and for the first time calls out in his own voice, with a full chest, brave and happy.", _M, 50),
    "g41a": ("[battle cry]<forceful>ツイン・ドラゴンズ！！</forceful>", "A small child with a small voice and a huge heart roars the name of his greatest technique. Loud, brave, joyful, voice cracking.", _M, 44), "g41b": ("[shouting with all his might]<forceful>ツイン！　ドラゴンズーッ！！</forceful>", "A small child with a small voice and a huge heart roars the name of his greatest technique. Loud, brave, joyful, voice cracking.", _M, 48),
    "g46a": ("[stunned, then laughing]……二？　……たった、二で！？", "A little child has lost by the smallest number in the world. Disbelief that turns into laughter.", _M, 54), "g46b": ("[puzzled]に？　……[laughing in disbelief]たった、にで！？", "A little child has lost by the smallest number in the world. Disbelief that turns into laughter, bright and high.", _M, 54),
    # mały
    "g02a": ("[jumping, waving, shouting happily]ここ！　ここだよ！", "A tiny child jumps up and down and waves at a giant, not scared at all. Bright, loud, bouncy, joyful.", _P, 38),
    "g11a": ("[stunned, tiny, hushed]……食べちゃった。", "A tiny child has just watched a little creature swallow a lion. Hushed, eyes wide as saucers, flat with amazement.", _P, 34), "g11b": ("[stunned, small]<soft>……たべちゃった。</soft>", "A tiny child has just watched a little creature swallow a lion. Hushed, breathless, amazed.", _P, 34),
    "g25a": ("[whispering, polite, sing-song]<whisper>……しつれいしまーす。</whisper>", "A tiny child tiptoes between giants and whispers a polite excuse-me. Very quiet, careful, cute, close to the microphone.", _P, 46), "g25b": ("[hushed, polite, sing-song]<soft>……しつれいしまーす。</soft>", "A tiny child tiptoes between giants and politely excuses himself under his breath. Very quiet, careful, cute.", _P, 46),
    "g26a": ("[whispering to himself, amazed]<whisper>……入っちゃった。</whisper>", "A tiny child has scored a goal that nobody saw and whispers it to himself. Amazed, secret, happy.", _P, 34), "g26b": ("[hushed, amazed]<soft>……はいっちゃった。</soft>", "A tiny child has scored a goal that nobody saw and says it to himself under his breath. Amazed, secret, happy.", _P, 34),
    "g30a": ("[bright, delighted]見えるよ！", "A tiny child answers at once, beaming, as if it were the best news in the world. Bright, warm, sincere.", _P, 28), "g30b": ("[beaming, joyful]<emphasis>みえるよ！</emphasis>", "A tiny child answers at once, beaming, as if it were the best news in the world. Bright, warm, sincere.", _P, 28),
    "g32a": ("[gentle, proud]ぼくのみんなは、いるよ。", "A tiny child looks back at his big friends who are searching for him in the dark. Soft, proud, completely sure.", _P, 48), "g32b": ("[soft, warm, sure]ぼくの、みんなは……いるよ。", "A tiny child looks back at his big friends who are searching for him in the dark. Soft, warm, a quiet smile.", _P, 52),
    "g34a": ("[thinking aloud, simple, honest]影は、けれないよ。", "A tiny child notices something very simple and says it out loud. Light, natural, honest, calm.", _P, 44), "g34b": ("[quiet, thoughtful, clear]<soft>影は……</soft>けれないよ。", "A tiny child notices something very simple and says it out loud. Soft, slow, natural, honest.", _P, 48),
    "g34c": ("[quiet, thoughtful, clear]かげは……けれないよ。", "A tiny child thinks for a long time and then says something very simple and true. Soft, calm, every word clear.", _P, 48),
    "g35a": ("[warm, slow, gentle smile]けったのは……きみだよ。", "The most important sentence of the story: a tiny child tells another lonely child who he really is. Slow, warm, soft, completely sure, a smile in the voice.", _P, 54), "g35b": ("[tender, quiet]<soft>けったのは……</soft>きみだよ。", "The most important sentence of the story: a tiny child tells another lonely child who he really is. Very soft, slow, warm, completely sure.", _P, 56),
    "g35c": ("[warm, certain]けったのは……<emphasis>きみ</emphasis>だよ。", "The most important sentence of the story: a tiny child tells another lonely child who he really is. Slow, warm, gentle, sincere.", _P, 54),
    "g43a": ("[battle cry, joyful]<forceful>かける、二！！</forceful>", "A tiny child shouts his motto as a battle cry, running shoulder to shoulder with his big brother. Loud, bright, fearless.", _P, 34), "g43b": ("[shouting with all his might]<forceful>かける、にーっ！！</forceful>", "A tiny child shouts his motto as a battle cry, running shoulder to shoulder with his big brother. Loud, bright, fearless.", _P, 36),
    "g47a": ("[proud, bright, happy]<fast>うん！　二！</fast>", "A tiny child is as proud as can be and the happiest in the world. Bright, bouncy, sincere.", _P, 28), "g47b": ("[proud, bright, happy]うん！　にぃ！", "A tiny child is as proud as can be and the happiest in the world. Bright, bouncy, sincere.", _P, 30),
    "g48a": ("[counting, sure of himself]きみは、一。ぼくは、二。……[lost, thinking hard]えっと……", "A tiny child does a very difficult sum, sure at first, then lost. Sincere, cute, trailing off.", _P, 78), "g48b": ("[counting on his wings]きみは、いち。　ぼくは、に。　……えっとぉ……", "A tiny child does a very difficult sum, sure at first, then lost. Sincere, cute, trailing off.", _P, 80),
    # kotek
    "g05a": ("[low, quiet, suspicious]……知り合いか。", "A cool young man of few words asks without turning his head. Quiet, low, dry.", _K, 38),
    "g22a": ("[hushed, alert]……今の音。……もう一回。", "A cool young man in total darkness hears a sound he knows. Hushed, alert, already understanding.", _K, 60),
    "g24a": ("[quiet, with a hidden smile]やつらには、見えない。……<emphasis>行け。</emphasis>", "A cool young man turns an insult into the best plan ever and sends his little partner forward. Low, quiet, a smile in the voice, full of trust.", _K, 66),
    "g42a": ("[calm, ready, warm]行くぞ、相棒。", "A cool young man calls the little one his partner for the first time. Low, firm, warm, ready to run.", _K, 36),
    "g52a": ("[breathless, afraid]……兄さん。", "A cool young man who is never afraid sees his older brother and is afraid. Breathless, almost a whisper, very quiet.", _K, 36), "g52b": ("[shocked, barely audible]<soft>……にいさん。</soft>", "A cool young man who is never afraid sees his older brother and is afraid. Breathless, low, very quiet, voice almost failing.", _K, 38),
    "g52c": ("<whisper>[frightened]……兄さん……。</whisper>", "A cool young man who is never afraid sees his older brother in the dark. One frightened whisper with no breath left.", _K, 38),
    # goryl
    "g10a": ("[waking up in the middle of a yawn, confused]……もう、始まった？", "A huge, tough man finishes a big yawn and has missed everything. Deep, sleepy, confused, rising at the end.", _G, 46), "g10b": ("[yawning]ふぁ……[confused, sleepy]もう、始まった？", "A huge, tough man finishes a big yawn and has missed everything. Deep, sleepy, confused, rising at the end.", _G, 50),
    "g13a": ("[straining, then roaring]カードボード……<forceful>タイタン！！</forceful>", "A huge, tough man calls out the name of his defence with his whole body. Deep, heroic, roaring.", _G, 56),
    "g20a": ("[panicking, loud]<fast>これ、だれの手だ！？</fast>", "A huge, tough man panics in total darkness because someone's hand is on him. Deep, loud, voice cracking.", _G, 38),
    # Lady Eight
    "g14a": ("[nonchalant]手なら、貸しますわ。……<forceful>八本！</forceful>", "A proud noble lady offers her help as if it were nothing and then pushes with all eight arms. Elegant, haughty, then powerful.", _L, 62), "g14b": ("[haughty, casual]<fast>手なら、貸しますわ。</fast>……[with all her might]はっぽん！", "A proud noble lady offers her help as if it were nothing and then pushes with all eight arms. Elegant, haughty, then powerful.", _L, 60),
    "g21a": ("[innocent, sincere question]……どの手ですの？", "A proud noble lady with eight arms asks a perfectly honest question in the dark. Elegant, puzzled, polite.", _L, 40),
    # gołąb
    "g16a": ("[dry, lecturing, rising]九引く八は……", "A tough old coach conducts the whole team like an orchestra and leaves the sum open for them. Dry, low, rising, waiting for the answer.", _B, 44),
    "g23a": ("[hushed, deadpan, firm]耳で、見ろ。", "A tough old coach gives the shortest briefing in the world, in total darkness. Hushed, dry, firm.", _B, 32),
    # mama, urzędnik, Nine, narrator
    "g54a": ("[suddenly serious, worried, hushed]……あの子は？", "A gentle mother realizes in the dark that her little son is not there. Soft, sudden, worried, rising.", _MM, 34),
    "g06a": ("[too quick, nervous, polite]……いいえ。", "A polite clerk who never hurries denies something a little too quickly. Soft, short, nervous.", _U, 28), "g06b": ("[startled, polite, quick]<fast>いいえ。</fast>", "A polite clerk who never hurries denies something a little too quickly. Soft, short, caught in the act.", _U, 24),
    "g38a": ("[formal, with hidden emotion]みんな、知ってました。……測ったの、わたしです。", "A polite clerk reports a fact in his official voice, but underneath he is deeply moved. Soft, flat, warm, slightly trembling at the end.", _U, 88), "g38b": ("[quiet, formal, moved]みんな、知ってました。……[soft, proud]はかったの、わたしです。", "A polite clerk reports a fact in his official voice, but underneath he is deeply moved. Soft, warm, gentle.", _U, 88),
    "g15a": ("[velvety, confident]ナイン・ライブズ。", "An elegant, slightly sleepy champion names his technique. Smooth, low, unhurried, absolutely certain.", _D, 40), "g15b": ("[velvety, proud]ナイン、ライブズ。", "An elegant, slightly sleepy champion names his technique. Smooth, low, unhurried, absolutely certain, every syllable clear.", _D, 42),
    "g50a": ("[aside, amused, quiet]……ここは、いつもこうだ。", "An elegant champion leans over to a newcomer and tells him from the corner of his mouth how things work here. Smooth, dry, quietly amused, warm.", _D, 52),
    "g07a": ("[whispering]<whisper>第五話。</whisper>", "The title call of a gentle anime episode, whispered because everything is dark. Low, warm, close to the microphone.", _N, 34), "g07b": ("[hushed, mysterious]<soft>第五話。</soft>", "The title call of a gentle anime episode, almost whispered because everything is dark. Low, warm, close to the microphone.", _N, 36),
    # komentator
    "g04a": ("[hushed, spooky]<soft>宇宙……</soft><forceful>チームだーっ！！</forceful>", "A sports commentator with a flashlight under his chin starts in a spooky hush and ends screaming. Hoarse, breathless.", _Q, 44), "g04b": ("[spooky, then screaming]うちゅう、チームだーーっ！！", "A sports commentator with a flashlight under his chin starts in a spooky hush and ends screaming. Hoarse, breathless.", _Q, 44),
    "g53a": ("[screaming, higher and higher]止めた！　……止めた！　……<forceful>止めたーーっ！！</forceful>", "An overexcited sports commentator screams after three saves in a row, each time higher, the last one with no air left. Hoarse, ecstatic.", _Q, 72), "g53b": ("[screaming]<fast>止めた！　止めた！</fast>　<forceful>とめたーーっ！！</forceful>", "An overexcited sports commentator screams after three saves in a row, each time higher, the last one with no air left. Hoarse, ecstatic.", _Q, 64),
    "g19a": ("[confused, unsure]え、ゴール？　……[panicking, shocked]ゴール！？　一対二！？", "A sports commentator cannot see anything in the dark and is not sure what happened. Confused, then shocked, squeaking.", _Q, 70),
    "g36a": ("[losing his mind, shrieking]二対二！？　いつのまに！？", "A sports commentator looks at the scoreboard and loses his mind. Shrieking, hoarse, voice cracking.", _Q, 48),
    "g40a": ("[hoarse, giving everything]<forceful>最後の、一本だーっ！</forceful>", "An overexcited sports commentator uses up the last of his voice to announce the last shot of the match. Hoarse, urgent, ecstatic.", _Q, 44),
    "g45a": ("[crying with joy, screaming]<forceful>三対二！！　決まったーっ！！</forceful>", "An overexcited sports commentator sobs and screams at the winning goal. Hoarse, voice breaking, ecstatic.", _Q, 48),
    # leniwiec
    "g08a": ("[in extreme slow motion, friendly]<slow>ゼーーー……ローーー……</slow>", "A friendly sloth announces his technique in extreme slow motion, wide awake, smiling. Every vowel is stretched endlessly.", _SL, 72), "g08b": ("[in extreme slow motion, proud]<slow>ぜぇーーー……ろぉーーー……</slow>", "A friendly sloth announces his technique in extreme slow motion, wide awake, smiling. Every vowel is stretched endlessly.", _SL, 72),
    "g09a": ("[in extreme slow motion, satisfied]<slow>……アワーーー。</slow>", "A friendly sloth finishes a word that he started a very long time ago, pleased with himself. Extremely slow, wide awake.", _SL, 42),
    "g51a": ("[in extreme slow motion, puzzled]<slow>……キャプテン……ちっちゃい……？</slow>", "A friendly sloth slowly realizes something that everybody else has known for a long time. Extremely slow, wide awake, honestly surprised, rising at the end.", _SL, 88), "g51b": ("[very slow, honestly surprised]<slow>キャプテーン……ちっちゃーい……？</slow>", "A friendly sloth slowly realizes something that everybody else has known for a long time. Extremely slow, wide awake, honestly surprised, rising at the end.", _SL, 88),
    # tygrys, ufoludek
    "g37a": ("[deep loyalty, tender, quiet]……キャプテン。", "A huge, calm tigress kneels down until her eyes are level with her tiny captain and says one word with all her love and loyalty. Low, warm, slow, not surprised at all.", _T, 40), "g37b": ("[tender, warm]<soft>キャプテン……。</soft>", "A huge, calm tigress kneels down until her eyes are level with her tiny captain and says one word with all her love and loyalty. Low, warm, slow, a gentle smile.", _T, 42),
    "g44a": ("[extremely polite, nervous]……けっこうです。", "A tiny alien looks at two roaring lions, swallows, and declines with perfect manners. Small, careful, courteous.", _X, 38), "g44b": ("[gulping, extremely polite]んっ……けっこうです。", "A tiny alien looks at two roaring lions, gulps, and declines with perfect manners. Small, careful, courteous.", _X, 42),
    # krótsze podejścia (limit czasu gra aktor, nie przyspieszanie) i urwane „nii…san”
    "g04c": ("[hushed, spooky]<soft>宇宙……</soft><forceful>チームだーっ！！</forceful>", "A sports commentator with a flashlight under his chin starts in a spooky hush and ends screaming. Hoarse, breathless.", _Q, 37),
    "g08c": ("[in extreme slow motion, friendly]<slow>ゼーーー……ローーー……</slow>", "A friendly sloth announces his technique in extreme slow motion, wide awake, smiling. Every vowel is stretched endlessly.", _SL, 50),
    "g09b": ("[in extreme slow motion, satisfied]<slow>……アワーーー。</slow>", "A friendly sloth finishes a word that he started a very long time ago, pleased with himself. Extremely slow, wide awake.", _SL, 32),
    "g18c": ("[quiet, slow, ominous]……消灯だ。", _WIELKI + ", quiet and frightening, switching off all the lights in the world.", _M, 33),
    "g27c": ("[roaring like a giant monster, loud]<forceful>見えん！　誰も見えんぞ！</forceful>　[tiny, exhausted sigh of relief]……<soft>ふう。</soft>", "A shy little child pretends to be a gigantic monster, loud and threatening, then drops the act and lets out one tiny, tired sigh.", _M, 78),
    "g36b": ("[losing his mind, shrieking]<fast>二対二！？　いつのまに！？</fast>", "A sports commentator looks at the scoreboard and loses his mind. Shrieking, hoarse, voice cracking.", _Q, 40),
    "g37c": ("[deep loyalty, tender, very slow]<slow>……キャプテン。</slow>", "A huge, calm tigress kneels down until her eyes are level with her tiny captain and says one word with all her love and loyalty. Low, warm, very slow, moved, a gentle smile.", _T, 36),
    "g41c": ("[battle cry]<forceful>ツイン・ドラゴンズ！！</forceful>", "A small child with a small voice and a huge heart roars the name of his greatest technique. Loud, brave, joyful, voice cracking.", _M, 36),
    "g45b": ("[crying with joy, screaming]<forceful>三対二！！　決まったーっ！！</forceful>", "An overexcited sports commentator sobs and screams at the winning goal. Hoarse, voice breaking, ecstatic.", _Q, 41),
    "g51c": ("[in extreme slow motion, puzzled]<slow>……キャプテン……ちっちゃい……？</slow>", "A friendly sloth slowly realizes something that everybody else has known for a long time. Extremely slow, wide awake, honestly surprised, rising at the end.", _SL, 66),
    "g52d": ("[stunned, voice failing]<soft>……兄……さん……。</soft>", "A cool young man who is never afraid sees his older brother and is afraid. The word breaks in the middle, almost no breath left, very quiet.", _K, 36), "g52e": ("[breathless, frightened]<soft>にい……さん……？</soft>", "A cool young man who is never afraid sees his older brother in the dark. The word breaks in the middle, trembling, very quiet, disbelief.", _K, 38),
    "g01c": ("[bored, menacing]誰だ。……見えないな。", _WIELKI + ", bored, because nobody is worth noticing.", _M, 52), "g12c": ("[commanding]月よ。……<emphasis>落ちろ。</emphasis>", _WIELKI + ", giving an order to the moon itself, certain, not shouting.", _M, 48),
    "g32c": ("[gentle, proud]ぼくのみんなは、いるよ。", "A tiny child looks back at his big friends who are searching for him in the dark. Soft, proud, completely sure.", _P, 40),
    "g38c": ("[formal, with hidden emotion]みんな、知ってました。……測ったの、わたしです。", "A polite clerk reports a fact in his official voice, but underneath he is deeply moved. Soft, flat, warm, slightly trembling at the end.", _U, 74),
    "g48c": ("[counting, sure of himself]きみは、一。ぼくは、二。……[lost, thinking hard]えっと……", "A tiny child does a very difficult sum, sure at first, then lost. Sincere, cute, trailing off.", _P, 68),
    # chór: każdy krzyczy sam, składa je CHOR
    **{"c17" + k: ("[shouting together with the whole team, joyful]<forceful>いちーっ！！</forceful>", "The whole team shouts the answer together at the top of their lungs. Short, loud, happy, one voice of many.", g, 24) for k, g in dict(p=_P, k=_K, g=_G, l=_L, b=_B, u=_U, d=_D, m=_MM).items()},
    **{"c49" + k: ("[shouting together with everybody, joyful]<forceful>さーん！！</forceful>", "Two whole teams shout the answer together at the top of their lungs. Short, loud, happy, one voice of many.", g, 24) for k, g in dict(p=_P, k=_K, g=_G, l=_L, b=_B, u=_U, d=_D, m=_MM, t=_T, x=_X, s=_SL).items()},
})

# ------------------------------------------------------------------ wybrane podejścia i charakteryzacja
G.WYSOCY += ("komentator", "smok", "smok_wielki", "ufoludek")
G.SALA = dict(ciemno=(0.07, 1.5), tytul5=(0.14, 1.4), pojedynki=(0.05, 1.0), zgaslo=(0.09, 1.8), sonar=(0.08, 1.5), nogi=(0.04, 0.9), lampa=(0.03, 0.5), swiatlo=(0.05, 1.1), final5=(0.05, 1.0), trzy=(0.04, 0.8), cien5=(0.06, 1.3))  # pogłos miejsca: w ciemności stadion odbija dalej, za kulisami jest cicho i blisko
_MA, _GO, _KA, _GB = dict(gardlo=1.06), dict(ton=0.84, gardlo=0.86), dict(gardlo=1.05), dict(ton=0.95)  # jak w odcinku 4
_SM, _TY, _UF = dict(ton=1.05, gardlo=1.06), dict(ton=1.06, gardlo=1.05), dict(gardlo=1.12)  # mały smok jeszcze ciut mniejszy, tygrysica bardziej kobieca, ufoludek malutki
_J = lambda k, **w: dict(k, **w)  # dodatki tego odcinka: tuba=dict(…) dla olbrzyma, szept=ile szeptu w głosie, dech: westchnienie
G.WYBRANE.clear(); G.WYBRANE.update(  # g32, g34, g35: mały mówi cicho, więc nisko; ton lekko w górę, żeby w ciemności nie mylił się ze smokiem (266 Hz)
    g01=K("g01a/002", db=-14.5, pauzy=(0.24,), tempo=1.09), g02=K("g02a/005", db=-15.5, pauzy=(0.14,), **_MA), g03=K("g03a/004", db=-15, pauzy=(0.22,), tempo=1.09), g04=K("g04c/006", db=-14, **_KA), g05=K("g05a/003", db=-17), g06=K("g06b/003", db=-17, tempo=1.15), g07=_J(K("g07a/005", db=-17, tempo=1.05), szept=0.6),
    g08=K("g08c/004", db=-16), g09=K("g09b/001", db=-16), g10=K("g10a/002", db=-15.5, **_GO), g11=K("g11b/005", db=-17.5, **_MA), g12=K("g12c/004", db=-14, pauzy=(None, 0.28, None), tempo=1.09), g13=K("g13a/002", db=-13.5, pauzy=(0.30,), **_GO), g14=K(("g14b/005", 0.0, 1.13, -2, 0.33), ("g14b/005", 1.50, 2.12, 2.5, 0), db=-15),
    g15=K("g15b/002", db=-16.5), g16=K("g16a/001", db=-16.5, **_GB), g17=K("c17p/002", db=-13.5), g53=K("g53a/004", db=-13, pauzy=(0.22, 0.22), **_KA), g18=K("g18c/004", db=-15, tempo=1.09), g19=K("g19a/003", db=-13.5, pauzy=(0.22, 0.28, None, None), **_KA), g20=K("g20a/005", db=-13.5, **_GO), g21=K("g21a/005", db=-16.5), g54=K("g54a/002", db=-16.5),
    g22=K("g22a/005", db=-17.5, pauzy=(0.40, None)), g23=K("g23a/001", db=-17.5, **_GB), g24=K("g24a/003", db=-17, pauzy=(0.42,)), g25=_J(K("g25a/001", db=-18.5, **_MA), szept=0.55), g26=_J(K("g26a/001", db=-18, **_MA), szept=0.5), g27=_J(K(("g27c/002", 0.02, 0.66, 0, 0.24), ("g27c/002", 0.985, 2.32, 0, 0), db=-14, tempo=1.05), tuba=dict(tuba=1.0, maly=0.25)), g28=_J(K(("g27c/002", 2.685, 3.10, 0, 0), db=-19, tempo=1.65, **_SM), dech=True),
    g29=K("g29a/003", db=-17.5, pauzy=(0.28,), **_SM), g30=K("g30a/004", db=-15.5, **_MA), g31=K("g31a/002", db=-18, pauzy=(0.45,), **_SM), g32=K("g32c/004", db=-17, ton=1.08, **_MA), g33=K("g33a/007", db=-18, **_SM), g34=K("g34c/007", db=-17, ton=1.08, **_MA), g35=K("g35b/003", db=-17, ton=1.10, pauzy=(None, 0.42), **_MA), g36=K("g36b/003", db=-13.5, **_KA), g37=K("g37c/006", db=-17, **_TY),
    g38=K("g38b/002", db=-17, pauzy=(None, 0.42, None, None)), g39=K("g39a/003", db=-15, pauzy=(0.30,), **_SM), g40=K("g40a/003", db=-13.5, pauzy=(0.2, None), **_KA), g41=K("g41c/008", db=-13.5, **_SM), g42=K("g42a/003", db=-16.5, pauzy=(0.22,)), g43=K("g43a/004", db=-14, **_MA), g44=K("g44a/005", db=-17, **_UF), g45=K("g45a/003", db=-13, pauzy=(0.12, None), **_KA),
    g46=K("g46a/003", db=-16, pauzy=(0.4, None), **_SM), g47=K("wzory/un_ni", db=-15.5, pauzy=(0.16,), **_MA), g48=K("g48c/004", db=-16.5, pauzy=(None, 0.24, 0.32, None), **_MA), g49=K("c49p/001", db=-13.5), g50=K("g50a/001", db=-17), g51=K("g51c/004", db=-16), g52=_J(K("g52c/005", db=-20, tempo=1.12), szept=0.35),
)
CHOR = dict(  # spóźnienia tak dobrane, żeby „chi” (ok. 0,34 s) i „a” (ok. 0,16 s) wypadały razem z dokładnością do 0,02 s
    g17=[("c17p/002", -16, 0.10, 1.0, 1.06, 0.045), ("c17k/003", -17, -0.35, 1.0, 1.0, 0.02), ("c17g/001", -16, 0.55, 0.84, 0.86, 0.0), ("c17l/002", -18, -0.6, 1.0, 1.0, 0.085), ("c17u/003", -19, 0.35, 1.0, 1.0, 0.0), ("c17d/002", -19, 0.7, 1.0, 1.0, 0.12), ("c17m/003", -19, -0.15, 1.0, 1.0, 0.07)],
    g49=[("c49p/001", -16, 0.05, 1.0, 1.06, 0.05), ("c49k/001", -17, -0.3, 1.0, 1.0, 0.01), ("c49g/002", -16, 0.5, 0.84, 0.86, 0.0), ("c49l/002", -18, -0.6, 1.0, 1.0, 0.045), ("c49b/001", -17, 0.75, 0.95, 1.0, 0.02), ("c49u/003", -19, 0.3, 1.0, 1.0, 0.035), ("c49d/002", -19, -0.75, 1.0, 1.0, 0.05), ("c49m/001", -19, -0.1, 1.0, 1.0, 0.03), ("c49t/001", -18, 0.6, 1.0, 1.0, 0.015), ("c49x/002", -18, -0.45, 1.0, 1.12, 0.07)])  # bez leniwca: on dopiero zauważy
CHOR_DL = dict(g17=0.73, g49=0.80)  # razem urywają (s)
# CHOR: kwestia → [(podejście, dB, strona, ton, gardło, spóźnienie w sekundach), …]
_charakter, _zagraj, _skladaj, _na_strony = G.charakter, G.zagraj, G.skladaj, G.na_strony


def charakter(kto, x):  # komentator dokładnie jak w odcinku 4, czterej nowi tutaj, reszta jak w odcinku 3
    if kto not in _PASMA: return _charakter(kto, x)
    dol, prog, st, *pasma = _PASMA[kto]; x = sosfilt(butter(2, dol, "high", fs=R, output="sos"), x); return W.eq(W.scisnij(x / np.abs(x).max(), prog, st), *pasma)


_PASMA = dict(komentator=(190, 0.22, 2.6, (900, 2200, 2), (2600, 6500, 3)), smok=(130, 0.22, 2.0, (250, 700, 1.5), (2500, 6000, 2.5)), smok_wielki=(110, 0.22, 2.2, (2500, 6000, 3)),
              leniwiec=(70, 0.2, 2.2, (120, 300, 2), (2000, 5000, 3)), tygrys=(80, 0.22, 2.2, (130, 300, 2), (2200, 5500, 2.5)), ufoludek=(220, 0.22, 2.2, (2600, 6500, 3)))


# ------------------------------------------------------------------ smok przez megafon: ten sam mały głos, tylko wolniejszy, niższy i z tuby
_pas = lambda x, a, b, n=2: sosfilt(butter(n, [a, b], "band", fs=R, output="sos"), x)
_jeden = lambda x: x / (np.abs(x).max() + 1e-12)
V, TON = 0.66, 0.49  # o ile wolniej kręci się „taśma” (całe gardło niżej) i o ile niżej idzie jeszcze sam ton; przy 0,55 i 0,58 Whisper gubił spółgłoski


def pod_spodem(y):  # oktawa niżej z samego tonu podstawowego (co drugi okres odwrócony): grzmot spod ziemi
    d = sosfiltfilt(butter(4, [50, 140], "band", fs=R, output="sos"), y); z = np.concatenate([[0], np.cumsum((d[1:] >= 0) & (d[:-1] < 0))]); return _jeden(_pas(d * np.where(z % 2, 1.0, -1.0), 28, 90))


def megafon(y, ziarno=1):  # tuba: wąskie pasmo z rezonansami, przester i trzaski membrany w głośnych miejscach
    r = np.random.default_rng(ziarno); u = _jeden(_pas(y, 300, 4200, 3)); u = _jeden(u + 0.9 * _pas(u, 850, 1250) + 0.7 * _pas(u, 2000, 2700)); d = _jeden(_pas(np.tanh(4.0 * (u + 0.10)) - np.tanh(0.40), 260, 5200))
    e = np.sqrt(np.convolve(y ** 2, np.ones(1440) / 1440, "same")); t = (r.random(len(y)) < 70 / R) * r.uniform(0.3, 1, len(y)) * r.choice([-1, 1], len(y)); return d + 0.30 * _jeden(_pas(t, 900, 5200)) * np.clip((e / e.max() - 0.25) / 0.5, 0, 1)


def olbrzym(x, tempo=1.09, tuba=0.9, maly=0.0):  # tempo: ile razy dłużej niż powiedział aktor; tuba: ile słychać samego megafonu; maly: ile prawdziwego, małego głosu tuż obok (dopiero za kulisami); z oryginału zawsze zostają spółgłoski (od 2,8 kHz), bo bez nich słychać tylko pomruk
    y = resample_poly(x, 100, int(round(100 * V))); G.NAJW[0] = 620; y = W.scisnij(_jeden(W.psola(y, tempo * V, TON)), 0.2, 2.6); w = 0.8 * y + tuba * megafon(y) + 0.35 * pod_spodem(y); m = _jeden(W.psola(x, tempo, 1.0)); n = min(len(m), len(w))
    w[:n] += 0.6 * sosfilt(butter(4, 2800, "high", fs=R, output="sos"), m)[:n] + maly * m[:n]; return _jeden(sosfilt(butter(2, 32, "high", fs=R, output="sos"), w))


def szept(x, ile, ziarno=3):  # ta sama wymowa bez strun głosowych: szum przepuszczony przez obwiednię głosu (wygładzone widmo klatka po klatce), zmieszany z tym, co powiedział aktor
    n, h = 1024, 256; r = np.random.default_rng(ziarno); o = np.hanning(n + 1)[:n]; y = np.concatenate([np.zeros(n), x, np.zeros(n)]); K_ = (len(y) - n) // h; S = np.fft.rfft(np.stack([y[k * h:k * h + n] * o for k in range(K_)]), axis=1); c = np.fft.irfft(np.log(np.abs(S) + 1e-7), axis=1); c[:, 84:-83] = 0
    E = np.exp(np.fft.rfft(c, axis=1).real) * np.interp(np.fft.rfftfreq(n, 1 / R), [0, 250, 700, 2500, 6000, 24000], [0.05, 0.12, 0.5, 1.3, 1.5, 0.8]); Z = np.fft.irfft(E * (r.normal(size=E.shape) + 1j * r.normal(size=E.shape)), axis=1) * o; w = np.zeros(len(y))
    for k in range(K_): w[k * h:k * h + n] += Z[k]
    w = w[n:n + len(x)]; return ile * w * 10 ** ((W.glosno(x) - W.glosno(w)) / 20) + (1 - ile) * x


def westchnienie(x):  # „fuu…”: najpierw samo powietrze, potem głos, który opada i znów zostaje powietrze
    t = np.linspace(0, 1, len(x)); return x * np.interp(t, [0, 0.10, 0.28, 0.45, 0.8, 1], [0, 0.35, 1, 0.8, 0.12, 0]) + szept(x, 1.0) * np.interp(t, [0, 0.06, 0.2, 0.45, 0.8, 1], [0, 0.6, 0.4, 0.28, 0.22, 0])


def zagraj(i):  # → gotowa kwestia mono, od pierwszej do ostatniej słyszalnej chwili
    if i in CHOR: return chor(i).mean(1)
    q = G.WYBRANE[i]
    if q.get("szept") or q.get("dech"): y = _zagraj(i); y = W.brzegi(westchnienie(y) if q.get("dech") else szept(y, q["szept"]), 0.004, 0.02); return y * 10 ** ((q["db"] - W.glosno(y)) / 20)
    if G.KTO[i] != "smok_wielki": return _zagraj(i)
    G.WYBRANE[i] = dict(q, tempo=1.0, ton=1.0, gardlo=1.0); y = _zagraj(i); G.WYBRANE[i] = q; y = W.brzegi(W.tnij(olbrzym(y, q["tempo"], **q.get("tuba", {})), zapas=(0.004, 0.02)), 0.004, 0.02); return y * 10 ** ((q["db"] - W.glosno(y)) / 20)


@functools.lru_cache(None)
def chor(i):  # każdy krzyczy swoim głosem, trochę kiedy indziej i skądinąd → stereo
    w = np.zeros((2 * R, 2)); dl = 0
    for p, db, strona, ton, gardlo, po in CHOR[i]:
        kto = p[3:p.index("/")]; x = W.wez(p); x = W.psola(x, 1.0, ton, gardlo) if (ton, gardlo) != (1, 1) else x; x = W.brzegi(W.tnij(W.scisnij(_jeden(x), 0.25, 2.2)), 0.003, 0.05); x *= 10 ** ((db - W.glosno(x)) / 20); a = int(po * R); w[a:a + len(x)] += _na_strony(x, strona); dl = max(dl, a + len(x))
    w = w[:min(dl, int(CHOR_DL[i] * R))]; n = int(0.07 * R); w[-n:] *= np.linspace(1, 0, n)[:, None]; return w * 10 ** ((-13.5 - W.glosno(w.mean(1))) / 20)


def na_strony(y, strona):  # chór ma swoje miejsca po obu stronach
    return chor(strona) if isinstance(strona, str) else _na_strony(y, strona)


def skladaj():  # jak zawsze, a do olbrzyma jeszcze echo od trybun i stuk włączanego megafonu
    from muzyka_instrumenty import poglos
    wy, J = _skladaj()
    for q in S.GLOSY:
        if q["kto"] != "smok_wielki": continue
        y = zagraj(q["id"]); b = np.zeros((len(y) + 3 * R, 2)); c = y
        for po, db, s, g in ((0.17, -10, -0.6, 2600), (0.33, -12, 0.6, 1900), (0.52, -15, -0.4, 1400), (0.83, -19, 0.4, 1000)): c = sosfilt(butter(2, g, "low", fs=R, output="sos"), y); a = int(po * R); b[a:a + len(c)] += _na_strony(c, s) * 10 ** (db / 20)
        b = b + poglos(b, 0.5, 2.8); p = G.P(q["od"]); b = b[:len(wy) - p]; wy[p:p + len(b)] += b * (0.6 if S.gdzie(q["od"])[0] == "lampa" else 1.0)
    return wy, J


G.charakter, G.zagraj, G.skladaj, G.na_strony = charakter, zagraj, skladaj, na_strony


def dlugosci():
    D = {q["id"]: math.ceil(len(zagraj(q["id"])) / R * KL) for q in S.GLOSY if q["id"] in G.WYBRANE}; print("NAGRANE = dict(" + ", ".join("%s=%d" % q for q in D.items()) + ")"); print("razem %.1f s mowy, %d kwestii" % (sum(D.values()) / KL, len(D)))
    for i, d in D.items():
        if d > S.DL[i]: print("  %s: %d klatek, w scenariuszu %d" % (i, d, S.DL[i]))
    return D


_IMIE = dict(smok_wielki="SMOK przez megafon", smok="SMOK bez megafonu", pingwin="MAŁY", kotek="KOTEK", goryl="GORYL", pajeczyca="LADY EIGHT", golab="TRENER GOŁĄB", urzednik="URZĘDNIK", dziewiatka="NINE", mama="MAMA", komentator="KOMENTATOR", narrator="NARRATOR", leniwiec="LENIWIEC", tygrys="TYGRYSICA", ufoludek="UFOLUDEK", druzyna="CHÓR DRUŻYNY")


_SCENA = dict(ciemno="Nikogo tu nie ma. Zaćmienie. Nasza dziewiątka stoi naprzeciw ogromnego cienia smoka. Mały macha mu z samego dołu, a olbrzym go nie widzi.", tytul5="Tytuł. Ciemna plansza, narrator szepcze „odcinek piąty”.",
              pojedynki="Cios za cios. Leniwiec zatrzymuje czas, kosmita połyka lwa, robot z pudeł łapie księżyc, Nine strzela dziewięć piłek naraz i wyrównuje, a komentator zdziera gardło.", zgaslo="Gasną światła. Smok strzela po ciemku i jest 1:2. W czerni widać same oczy, a małego nigdzie nie ma.",
              sonar="Patrz uszami. Kotek poznaje „pof” małego. Drużyna gra na słuch i wypuszcza go naprzód.", nogi="Przepraszam. Mały przechodzi szeptem między nogami olbrzymów i strzela gola, którego nikt nie widział.", lampa="Dwóch małych. Za kulisami olbrzym okazuje się malutkim smokiem z megafonem. Najważniejsza rozmowa odcinka.",
              swiatlo="Wszyscy widzą. Światło wraca, drużyna patrzy na prawdziwego kapitana i nikt się nie śmieje.", final5="Ostatni strzał. Dwa smoki na dwa lwy, 3:2 dla nas.", trzy="Działanie. Smok przegrał o dwa. Mały liczy: ty jeden, ja dwa, razem…", cien5="Zostało siedem. Leniwiec dopiero teraz zauważa, że kapitan jest mały. W cieniu stoi brat kotka z siódemką.")


def posluchaj():  # rozmowy ułożone jak w filmie (przerwa między kwestiami najwyżej 1,2 s, bo akcji tu nie widać), dzwoneczek to nowa scena; MP3, opis scen z czasami i to samo z napisami jako MP4
    f, nowe, skad, gdzie, wy, przed, sceny = 24, [], {}, S.gdzie, os.path.join(G.WY, "glosy_po_kolei"), None, []
    for q in S.GLOSY:
        sc = gdzie(q["od"])[0]; nowa = not sceny or sceny[-1][0] != sc; f += 0 if not przed else 54 if nowa else min(max(q["od"] - przed, 0), 36); przed = q["do"]
        if nowa: sceny.append((sc, f - 22))
        d = math.ceil(len(zagraj(q["id"])) / R * KL); nowe.append(dict(q, od=f, do=f + d)); skad[f] = q["od"]; f += d
    S.GLOSY[:], S.N, S.gdzie, G.N = nowe, f + 40, lambda k: gdzie(skad[k]), (f + 40) * R // KL
    w = skladaj()[0]; w *= 10 ** ((-15 - W.glosno(w.mean(1))) / 20); s = np.arange(R) / R; ding = (np.sin(2 * np.pi * 1318.5 * s) + 0.5 * np.sin(2 * np.pi * 1975.5 * s)) * np.exp(-5.5 * s) * 0.05
    for _, k in sceny: a = G.P(k); w[a:a + R] += ding[:len(w) - a, None]
    m = np.minimum(1, 0.85 / np.maximum(maximum_filter1d(np.abs(w).max(1), 481), 1e-9)); w *= uniform_filter1d(m, 241)[:, None]; os.makedirs(G.WY, exist_ok=True); wavfile.write(wy + ".wav", R, (np.clip(w, -1, 1) * 32767).astype(np.int16))
    ff = lambda *a: subprocess.run(["ffmpeg", "-v", "error", "-y", *a], cwd=G.WY, check=True, stdin=subprocess.DEVNULL); ff("-i", "glosy_po_kolei.wav", "-c:a", "libmp3lame", "-b:a", "192k", "-metadata", "title=Odcinek 5: same głosy", "glosy_po_kolei.mp3")
    mm = lambda k: "%d:%02d" % (k // KL // 60, k // KL % 60); czysty = lambda s, n=" ": (s or "„odcinek piąty”").replace("^", "").replace(" / ", n); L = ["ODCINEK 5 „I CAN'T SEE YOU”: same głosy, bez muzyki i efektów. Dzwoneczek to nowa scena; długie przerwy na akcję są skrócone do 1,2 s."]
    for n, (sc, k) in enumerate(sceny): L += ["", "%s  %d. %s" % (mm(k), n + 1, _SCENA[sc])] + ["      %s  %s  %s: %s" % (mm(q["od"]), q["id"], _IMIE[q["kto"]], czysty(q["en"])) for q in nowe if gdzie(skad[q["od"]])[0] == sc]
    open(wy + "_opis.txt", "w", encoding="utf-8-sig").write("\n".join(L) + "\n")
    czas = lambda k: "%d:%02d:%05.2f" % (k // KL // 3600, k // KL // 60 % 60, k / KL % 60); A = ["[Script Info]", "PlayResX: 720", "PlayResY: 720", "WrapStyle: 0", "[V4+ Styles]", "Format: Name, Fontname, Fontsize, PrimaryColour, OutlineColour, Bold, Outline, Shadow, Alignment, MarginL, MarginR, MarginV"]
    A += ["Style: %s,%s,%d,%s,&H00301A10,%d,0,0,%d,40,40,%d" % s for s in (("scena", "Segoe UI", 24, "&H00B09880", 0, 8, 26), ("kto", "Segoe UI", 42, "&H0037C8FF", 1, 8, 170), ("en", "Segoe UI", 54, "&H00FFFFFF", 1, 5, 0), ("jp", "Yu Gothic", 28, "&H00D8B8A0", 0, 2, 130), ("gra", "Segoe UI", 26, "&H00D8B8A0", 0, 2, 50))] + ["[Events]", "Format: Layer, Start, End, Style, Text"]
    for (sc, k), (_, kon) in zip(sceny, sceny[1:] + [(None, S.N)]): A.append("Dialogue: 0,%s,%s,scena,%s" % (czas(k), czas(kon), _SCENA[sc]))
    for n, q in enumerate(nowe): kon = min(q["do"] + 18, nowe[n + 1]["od"] - 2 if n + 1 < len(nowe) else S.N); A += ["Dialogue: 0,%s,%s,%s,%s" % (czas(q["od"] - 2), czas(kon), s, x) for s, x in (("kto", "%s  ·  %s" % (q["id"], _IMIE[q["kto"]])), ("en", czysty(q["en"], "\\N")), ("jp", q["jp"]), ("gra", q["gra"]))]
    open(wy + ".ass", "w", encoding="utf-8-sig").write("\n".join(A)); ff("-f", "lavfi", "-i", "color=c=0x101A30:s=720x720:r=%d:d=%.3f" % (KL, S.N / KL), "-i", "glosy_po_kolei.wav", "-vf", "subtitles=glosy_po_kolei.ass", "-c:v", "libx264", "-preset", "veryfast", "-crf", "26", "-pix_fmt", "yuv420p", "-threads", "4", "-c:a", "libmp3lame", "-b:a", "192k", "-shortest", "-movflags", "+faststart", "glosy_po_kolei.mp4")
    os.remove(wy + ".ass"); os.remove(wy + ".wav"); print("%s.mp3 (.mp4, _opis.txt): %.1f s, %d kwestii, %d scen" % (wy, S.N / KL, len(nowe), len(sceny)))


if __name__ == "__main__":
    {"generuj": lambda: G.generuj(*sys.argv[2:]), "czasy": lambda: G.main(True), "dlugosci": dlugosci, "posluchaj": posluchaj}.get("".join(sys.argv[1:2]), G.main)()
